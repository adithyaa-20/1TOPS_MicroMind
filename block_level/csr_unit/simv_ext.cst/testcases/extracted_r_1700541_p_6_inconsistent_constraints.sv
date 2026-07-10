class c_1700541_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700541_6;
    c_1700541_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z1z0z0x11z1x010zxz00xzzxx1101z0zxzzxzxxzxzxzxxxzxzzxzzzzxxzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
