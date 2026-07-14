class c_415_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_415_5;
    c_415_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx10z01xxx1zxx1xzxx1zzz00xzx11z1xxxzxzxzzxxzzxzzzxzxxxzzzxxxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
