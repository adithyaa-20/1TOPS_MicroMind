class c_1702036_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702036_6;
    c_1702036_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z00z0z1zz0x1x0z1111z010xzxz11z1xzzxxxzzzzzxzxxzxzzxzzxxzxzxxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
