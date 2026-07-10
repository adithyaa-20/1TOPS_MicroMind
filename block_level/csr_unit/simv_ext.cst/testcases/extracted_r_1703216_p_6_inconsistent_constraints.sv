class c_1703216_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1d;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703216_6;
    c_1703216_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x000x1xxxz0zxx1000011xxzzz1z1101zzxzzzzzxzxzzxxzxxxxxzzzzxxxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
