class c_1700267_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700267_6;
    c_1700267_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x0010zzz10xzx0z1zz0xxx1xxx0x001zxzzxzxzzxzzxxzxxzzzzxzxzxxxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
