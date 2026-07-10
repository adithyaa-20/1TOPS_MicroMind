class c_1701487_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'he;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701487_6;
    c_1701487_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzz0z01zx1xx11xz0xz0x1z101zz00zzzzxzzzzzxzxxxxzzzzxxzxxzxzzxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
