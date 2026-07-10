class c_1700456_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700456_6;
    c_1700456_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x1x0xzx0z01xz00z1xx10xz1x11z001xzzxxxzzxxzzzxzzxxzzzzxzzxxxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
