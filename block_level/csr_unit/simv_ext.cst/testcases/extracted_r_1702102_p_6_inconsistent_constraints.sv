class c_1702102_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702102_6;
    c_1702102_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x0zz1xzzz0x1x1x11100xz1zxz001z0xxzxxxzxxzzxxzxxzxxxzxzxxzxxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
