class c_1700977_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700977_6;
    c_1700977_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11x001x10z1z011111z001z1zxzx0x00xzzzzxxxzzxzxxzxzxxzzzxzxzxxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
