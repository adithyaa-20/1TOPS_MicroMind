class c_1701951_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701951_6;
    c_1701951_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00xz0z0x1z0000zxz1xz0zx1z01zzxx0xxxxzzxxxxzxzzzzxxzxxxxzxxzxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
