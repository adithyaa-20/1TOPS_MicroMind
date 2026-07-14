class c_296_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_296_5;
    c_296_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1111x1xxzxzzzz01xz1x0z101z0zxxxzxzxzxxxzxzxzzzxxzxzzzxzxzzxzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
