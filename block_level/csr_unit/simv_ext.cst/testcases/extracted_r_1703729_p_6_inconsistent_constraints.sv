class c_1703729_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h8;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703729_6;
    c_1703729_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz01xzx1xz110xz1xxzz00101zz0zz0xxzzzxxzxzxxzzxzxzxzzxxzzxxxxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
