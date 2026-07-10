class c_1700883_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h8;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700883_6;
    c_1700883_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xzxx0z01xz1z1x1xzz0zz0xxz1x0zx1xzzxxzxzzxzxzxxzxzzzxxzzzxzxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
