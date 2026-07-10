class c_1703107_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703107_6;
    c_1703107_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z1z001z1x011x111x110x10zxxxxx0xxzzxzzxzzxzxxzxxzxzxxzzzzxzxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
