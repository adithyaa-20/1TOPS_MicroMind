class c_1700345_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700345_6;
    c_1700345_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxx0zz1zx0x0zz10x0x001z1z1x0zz10zzzzxxxxzxxxxxzzxzxxxxzxxzzxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
