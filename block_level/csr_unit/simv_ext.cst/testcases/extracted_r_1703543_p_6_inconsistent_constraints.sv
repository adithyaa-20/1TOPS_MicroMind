class c_1703543_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703543_6;
    c_1703543_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx00x111x110z00z00xzz1xx0z1xx011zxzxzzxzxxxxxzzzxzzzzxzxxzxzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
