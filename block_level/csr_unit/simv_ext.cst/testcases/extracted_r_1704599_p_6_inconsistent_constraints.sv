class c_1704599_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704599_6;
    c_1704599_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x1x0xz0x01xx100x0z00xxzz101x100zxxzxxxzzxxxxzzzxxxxxxxxxxxxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
