class c_1702228_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702228_6;
    c_1702228_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxx100x101xz0x1xx100xx1x0xxz00xxzzxxxzzxxzzxzzxzzxxzzxzzxxzxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
