class c_1701057_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701057_6;
    c_1701057_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1111zxzxxz11z1101000x010xz11x0z0xxzzxzxxzxzxxxzxzzzzzxxxzzxxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
