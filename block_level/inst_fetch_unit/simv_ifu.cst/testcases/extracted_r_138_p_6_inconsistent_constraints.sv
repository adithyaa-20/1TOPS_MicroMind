class c_138_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_138_6;
    c_138_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1101x111x0010zz00xzxzz0xzz0zxxzzxxxzzzxzxzxxxxxxxzxxzxzxzxzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
