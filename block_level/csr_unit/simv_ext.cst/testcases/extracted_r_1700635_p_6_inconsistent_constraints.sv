class c_1700635_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700635_6;
    c_1700635_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "010xzx00z110x101z1z1zxxz01xzxzzzxzzxxxzxxxzxxzzzxzzxzxxzzxzxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
