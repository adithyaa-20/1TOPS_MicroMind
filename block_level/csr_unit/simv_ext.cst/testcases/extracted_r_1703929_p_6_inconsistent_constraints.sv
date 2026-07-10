class c_1703929_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'he;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703929_6;
    c_1703929_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z11xzz0x00xz11xz1x0xzxz0011zx0x0xxzzxzzxxzzxzxzzzzxxxzzzzzzxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
