class c_1704896_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704896_6;
    c_1704896_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11z111xx11010xzzx1zx11z1zz01111zxzzzzzxxxzzxxzzzxzzxzxxzzzxzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
