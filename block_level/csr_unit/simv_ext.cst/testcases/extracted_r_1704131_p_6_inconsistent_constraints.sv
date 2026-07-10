class c_1704131_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h8;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704131_6;
    c_1704131_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzzx00z0z110zxz01001z00x1z1zx10zzxxxzzxzxxxxzzxzxxxzzzxzxzzxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
