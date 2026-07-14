class c_70_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_70_5;
    c_70_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzx0x0z0110xx1xz01x1zz11zxxzz11zxxzzxxxxzzxzzxzzxxxzxzzxxzxxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
