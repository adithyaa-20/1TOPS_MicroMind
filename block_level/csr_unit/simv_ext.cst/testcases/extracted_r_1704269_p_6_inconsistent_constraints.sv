class c_1704269_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704269_6;
    c_1704269_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "100010101x01xx0xz00x1zxz1x000000zxzxxxzzxxxzzxxxxxzzzxzxxxxzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
