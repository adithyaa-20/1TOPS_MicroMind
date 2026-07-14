class c_329_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_329_5;
    c_329_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz0xzx0xzxx1zz1x00z0z1z1100xz011xzxzzzzxxzzxxxzzxxxzxzxxzzzxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
