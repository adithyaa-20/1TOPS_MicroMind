class c_1700815_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700815_6;
    c_1700815_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1011xz00x10xx0000z1x1z111x110101xxzxxxzzzzxzzxzxzzzxxzxxxzzxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
