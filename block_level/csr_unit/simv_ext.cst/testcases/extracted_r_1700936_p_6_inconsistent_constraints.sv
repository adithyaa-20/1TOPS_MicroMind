class c_1700936_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700936_6;
    c_1700936_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x1zx1z00z1100xxx1z101x0100111z1xzxzzzxzxxxzzzzxzzzzzxzxxxxxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
