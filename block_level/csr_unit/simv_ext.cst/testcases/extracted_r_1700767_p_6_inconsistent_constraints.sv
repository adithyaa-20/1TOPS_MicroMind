class c_1700767_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700767_6;
    c_1700767_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01zxxxxx0z010x0xz1x0x1010x01111zxxxzzxzxxxxzxxzzzxxzxzxxzzxzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
