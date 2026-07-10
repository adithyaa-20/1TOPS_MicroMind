class c_1704581_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704581_6;
    c_1704581_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1xx00z00z0x0xzx111000x0x00x010xzxxzxzzxxzzzzzzzzzxzxxzxxxzxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
