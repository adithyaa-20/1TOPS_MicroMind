class c_1700576_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h8;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700576_6;
    c_1700576_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzx001x11x0x000xzz00xz0110010zz0zxzzxzzxzzxxzxxxxzxxzxzxzxxxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
