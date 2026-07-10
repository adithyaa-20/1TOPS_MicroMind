class c_1704901_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704901_6;
    c_1704901_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzz1z1z00x10011x0x0z0z0zz00z10zzzzzzzzzxxzzzxzzzzzxxzzxxxxxxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
