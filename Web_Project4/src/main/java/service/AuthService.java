/**
 *
 * Author : Nguyen Trung Hieu & Nguyen Thi Phuong Linh
 * Date : 05/04/2026
 * Description : Gom logic xac thuc/kiem tra trang thai user de tai su dung.
 */
package service;

import DAO.UsersDAO;
import model.UsersDTO;
import util.HashUtil;

public class AuthService {

    public boolean isLoginKeyExist(String loginKey) {
        return new UsersDAO().isLoginKeyExist(loginKey);
    }

    public Integer getUserStatusByLoginKey(String loginKey) {
        return new UsersDAO().getUserStatusByLoginKey(loginKey);
    }

    public UsersDTO authenticateByLoginKey(String loginKey, String rawPassword) {
        if (loginKey == null || loginKey.trim().isEmpty() || rawPassword == null) {
            return null;
        }

        UsersDAO dao = new UsersDAO();
        UsersDTO acc = dao.loginWithRawPasswordByLoginKey(loginKey, rawPassword);
        if (acc == null) {
            acc = dao.loginByLoginKey(loginKey, HashUtil.md5(rawPassword));
        }
        if (acc == null) {
            acc = dao.loginByLoginKey(loginKey, HashUtil.md5Utf8(rawPassword));
        }
        if (acc == null) {
            acc = dao.loginByLoginKey(loginKey, HashUtil.md5Windows1258(rawPassword));
        }
        return acc;
    }

    public UsersDTO getActiveUserById(Integer userId) {
        if (userId == null || userId <= 0) {
            return null;
        }
        UsersDTO user = new UsersDAO().getUserById(userId);
        if (user == null || user.getStatus() == 0) {
            return null;
        }
        return user;
    }
}
