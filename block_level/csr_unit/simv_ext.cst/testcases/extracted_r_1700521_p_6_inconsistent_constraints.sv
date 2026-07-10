class c_1700521_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700521_6;
    c_1700521_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00x0z00z0xz0x1z0z01zx00zxzx0011zzxzzxzxxxxzzzzxxxxzxxzzzxzzxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
