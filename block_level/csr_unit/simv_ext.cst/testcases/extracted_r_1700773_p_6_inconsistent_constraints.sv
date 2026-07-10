class c_1700773_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700773_6;
    c_1700773_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz000xxxz1z0x0z1xz0z110x1xxx11x1xzzzzxzzxxzzxxzxxxzxzzzxxxzxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
