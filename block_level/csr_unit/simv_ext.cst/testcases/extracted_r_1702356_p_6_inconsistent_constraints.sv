class c_1702356_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'ha;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702356_6;
    c_1702356_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00x1x0x1z00z0xxzx10zxz1zz111x1zzzxzxzxxxzxzzxxzxxzzzzzxzzzxzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
