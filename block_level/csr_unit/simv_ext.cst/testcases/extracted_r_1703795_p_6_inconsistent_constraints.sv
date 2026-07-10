class c_1703795_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703795_6;
    c_1703795_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0x0100zz0001x0xz1zz1zz000xx110xzzzxzxxxzzxzxzxzxxzxxxzxzxzzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
