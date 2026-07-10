class c_1700486_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700486_6;
    c_1700486_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x00z0001z0100xz10xzz1xz0x01z110zxxzzxxzzxzzxxxxzzzxzzxzzxxzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
