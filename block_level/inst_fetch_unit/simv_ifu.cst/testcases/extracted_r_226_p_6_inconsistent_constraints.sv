class c_226_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_226_6;
    c_226_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11zx0zx1zz0zxzzzxxz0x0x1xzx0x0zzzzzzzxzzzxxzxzxzxxzxzzxzzxxxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
