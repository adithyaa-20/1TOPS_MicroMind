class c_1704445_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704445_6;
    c_1704445_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzzzzxz0x111zx0000z00xzz1x1xx11xzzzzzzzzzxzzxzzxzxxxxzzxzzzzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
