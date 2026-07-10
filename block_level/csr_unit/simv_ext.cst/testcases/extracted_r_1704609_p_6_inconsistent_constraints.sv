class c_1704609_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704609_6;
    c_1704609_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxz1z1x01zxzxzxxzzx1100111x10zx1xxxxzxzzxxxxzxzxxxzxxxzzxxzxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
