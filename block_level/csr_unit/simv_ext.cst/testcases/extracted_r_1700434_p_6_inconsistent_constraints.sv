class c_1700434_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700434_6;
    c_1700434_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10z110xxxz10x101x0z0zx0xzx10010xzxzxxxzxxxxxxxxzxxzxzzxzzzzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
