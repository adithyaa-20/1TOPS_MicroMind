class c_1701278_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701278_6;
    c_1701278_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0100xx011xzz01xx10000z0xx111x0xzxzzxzxzzzzxzzzzxxxzxxxzxzzzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
