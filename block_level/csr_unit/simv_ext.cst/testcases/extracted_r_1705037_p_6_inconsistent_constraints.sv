class c_1705037_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705037_6;
    c_1705037_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xx111z00zzzxz110x0x1zxx0xzxzx01zxxxxxzxzzxzxxxzzzzzzxxxxzxxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
