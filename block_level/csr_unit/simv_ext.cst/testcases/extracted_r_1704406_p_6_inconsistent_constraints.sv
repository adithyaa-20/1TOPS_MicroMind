class c_1704406_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704406_6;
    c_1704406_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz1xx0x10010z00011zz1x1110zxx000xzzxxxxxxxxxxzzzzzzzzxxxzxzxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
