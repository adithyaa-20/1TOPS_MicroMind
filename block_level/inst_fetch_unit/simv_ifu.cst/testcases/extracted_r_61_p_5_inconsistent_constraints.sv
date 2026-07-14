class c_61_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_61_5;
    c_61_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "001z1xxx01x0xz1zz1001zx1z00xzzzzzxzxxzzzxxzzxxxzxzxzzzzxzzxzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
