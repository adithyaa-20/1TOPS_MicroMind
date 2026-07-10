class c_1703834_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'ha;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703834_6;
    c_1703834_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xxz0z1x0zz111011100000xz111x00xxzzxxzxxxzzxxxzxxzzzzxzxzzzxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
