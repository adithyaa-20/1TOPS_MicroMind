class c_1702519_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702519_6;
    c_1702519_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx1111z00z1000z010zz1zx1111x00z1xxxxzzxzxzzxxzxxxzzxxxzxxxzzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
