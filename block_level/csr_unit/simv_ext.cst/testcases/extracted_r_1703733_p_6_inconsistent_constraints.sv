class c_1703733_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703733_6;
    c_1703733_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xx0z1zz01xz0xzzz11x0xx00x1z1zx1zzzzxzxxxxzzzzzxxzxzxxzzzxxxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
